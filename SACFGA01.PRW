#Include "totvs.ch"
#Include "FWMVCDef.ch"

// Posições do array retornado por LeSX6()
#Define SX6_ACHOU  1
#Define SX6_DESCR  2
#Define SX6_CONTE  3

/*/{Protheus.doc} SACFGA01
Catálogo de Parâmetros Customizados.
Lista os parâmetros cadastrados no catálogo (SZP) e exibe, ao lado da
descrição detalhada, a descrição padrão e o conteúdo atual do SX6.
Edita somente os campos da SZP: o conteúdo do parâmetro é exibido em
modo leitura e continua sendo alterado pelo Configurador.
Restrinja o acesso à rotina pela permissão de menu.
@type User Function
@author João Vitor Camargo
@since 07/10/2026
/*/
User Function SACFGA01()
    Local oBrowse  := Nil
    Local aColunas := {}

    aColunas := MontaColunas()

    oBrowse := FWMBrowse():New()
    oBrowse:SetAlias("SZP")
    oBrowse:SetMenuDef("SACFGA01")
    oBrowse:SetDescription("Catálogo de Parâmetros Customizados")
    oBrowse:SetColumns(aColunas)
    oBrowse:Activate()
Return

/*/{Protheus.doc} MenuDef
Opções do browse. Sem exclusão na v1, para não perder documentação
sem rastro enquanto o log de alterações não existe.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@return array, opções de menu
/*/
Static Function MenuDef()
    Local aRotina := {}

    ADD OPTION aRotina TITLE "Visualizar" ACTION "VIEWDEF.SACFGA01" OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE "Incluir"    ACTION "VIEWDEF.SACFGA01" OPERATION 3 ACCESS 0
    ADD OPTION aRotina TITLE "Alterar"    ACTION "VIEWDEF.SACFGA01" OPERATION 4 ACCESS 0
Return aRotina

/*/{Protheus.doc} ModelDef
Modelo de dados da SZP, com dois campos virtuais somente leitura
(descrição padrão e conteúdo atual do SX6).
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@return object, modelo MVC
/*/
Static Function ModelDef()
    Local oModel  := Nil
    Local oStruct := FWFormStruct(1, "SZP")

    // Campo virtual: descrição padrão do parâmetro no SX6
    oStruct:AddField("Desc. Padrão", "Descrição do parâmetro no SX6", "ZP_DSCSX6", "C", 160, 0, ;
        Nil, Nil, Nil, .F., {|| IniVirtual(SX6_DESCR)}, .F., .T., .T.)

    // Campo virtual: conteúdo atual do parâmetro no SX6
    oStruct:AddField("Conteúdo Atual", "Conteúdo atual do parâmetro no SX6", "ZP_CNTSX6", "C", 250, 0, ;
        Nil, Nil, Nil, .F., {|| IniVirtual(SX6_CONTE)}, .F., .T., .T.)

    // Na inclusão, ao digitar o parâmetro, carrega os dados do SX6
    oStruct:AddTrigger("ZP_PARAM", "ZP_DSCSX6", {|| .T.}, {|| GatSX6(SX6_DESCR)})
    oStruct:AddTrigger("ZP_PARAM", "ZP_CNTSX6", {|| .T.}, {|| GatSX6(SX6_CONTE)})

    // O nome do parâmetro não pode ser alterado depois de incluído
    oStruct:SetProperty("ZP_PARAM", MODEL_FIELD_NOUPD, .T.)

    oModel := MPFormModel():New("SACFGA1M", Nil, {|oMdl| PosValida(oMdl)}, Nil, Nil)
    oModel:AddFields("SZPMASTER", Nil, oStruct)
    oModel:SetPrimaryKey({"ZP_FILIAL", "ZP_PARAM"})
    oModel:SetDescription("Catálogo de Parâmetros Customizados")
    oModel:GetModel("SZPMASTER"):SetDescription("Parâmetro")
Return oModel

/*/{Protheus.doc} ViewDef
Tela de inclusão, alteração e visualização.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@return object, view MVC
/*/
Static Function ViewDef()
    Local oModel  := FWLoadModel("SACFGA01")
    Local oStruct := FWFormStruct(2, "SZP")
    Local oView   := Nil

    oStruct:AddField("ZP_DSCSX6", "021", "Desc. Padrão", "Descrição do parâmetro no SX6", ;
        {"Descrição cadastrada no dicionário (SX6). Somente leitura."}, ;
        "C", "", Nil, "", .F., Nil, Nil, Nil, Nil, Nil, .T.)

    oStruct:AddField("ZP_CNTSX6", "022", "Conteúdo Atual", "Conteúdo atual do parâmetro no SX6", ;
        {"Conteúdo atual do parâmetro. Somente leitura: alterações continuam pelo Configurador."}, ;
        "C", "", Nil, "", .F., Nil, Nil, Nil, Nil, Nil, .T.)

    // Preenchido pela rotina na gravação
    oStruct:SetProperty("ZP_USRALT", MVC_VIEW_CANCHANGE, .F.)

    oView := FWFormView():New()
    oView:SetModel(oModel)
    oView:AddField("VIEW_SZP", oStruct, "SZPMASTER")
    oView:CreateHorizontalBox("TELA", 100)
    oView:SetOwnerView("VIEW_SZP", "TELA")
Return oView

/*/{Protheus.doc} PosValida
Pós-validação do modelo.
Inclusão: só aceita parâmetro existente no SX6, com qualquer nome (a
duplicidade é barrada pela chave única ZP_FILIAL+ZP_PARAM).
Inclusão/alteração: valida o delimitador e grava quem alterou.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param oModel, object, modelo MVC
@return logical, .T. se válido
/*/
Static Function PosValida(oModel)
    Local lRet     := .T.
    Local oFld     := Nil
    Local nOper    := 0
    Local cParam   := ""
    Local cDelim   := ""
    Local cUsuario := ""
    Local aSX6     := {}

    oFld   := oModel:GetModel("SZPMASTER")
    nOper  := oModel:GetOperation()
    cParam := Upper(AllTrim(oFld:GetValue("ZP_PARAM")))
    cDelim := AllTrim(oFld:GetValue("ZP_DELIM"))

    If nOper == MODEL_OPERATION_INSERT
        aSX6 := LeSX6(cParam)
        If !aSX6[SX6_ACHOU]
            Erro("O parâmetro " + cParam + " não existe no SX6.", ;
                "Cadastre o parâmetro no Configurador antes de incluí-lo no catálogo.")
            lRet := .F.
        Else
            oFld:LoadValue("ZP_PARAM", PadR(cParam, TamSX3("ZP_PARAM")[1]))
        EndIf
    EndIf

    If lRet .And. !Empty(cDelim) .And. !(cDelim $ "/;")
        Erro("Delimitador inválido: " + cDelim, "Use / ou ; ou deixe em branco.")
        lRet := .F.
    EndIf

    If lRet .And. (nOper == MODEL_OPERATION_INSERT .Or. nOper == MODEL_OPERATION_UPDATE)
        cUsuario := Left(UsrRetName(RetCodUsr()), TamSX3("ZP_USRALT")[1])
        oFld:LoadValue("ZP_USRALT", cUsuario)
    EndIf
Return lRet

/*/{Protheus.doc} LeSX6
Lê o parâmetro no SX6 (primeiro na filial corrente, depois na filial
em branco). É o único ponto da rotina que acessa o dicionário: se o
ambiente exigir outra forma de leitura, só esta função muda.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param cParam, character, nome do parâmetro
@return array, {lAchou, cDescricao, cConteudo}
/*/
Static Function LeSX6(cParam)
    Local aArea    := GetArea()
    Local aAreaSX6 := SX6->(GetArea())
    Local aRet     := {.F., "", ""}
    Local cVar     := ""
    Local cFilSX6  := ""
    Local lAchou   := .F.

    cVar    := PadR(Upper(AllTrim(cParam)), Len(SX6->X6_VAR))
    cFilSX6 := PadR(cFilAnt, Len(SX6->X6_FIL))

    SX6->(DbSetOrder(1))
    lAchou := SX6->(DbSeek(cFilSX6 + cVar))
    If !lAchou
        lAchou := SX6->(DbSeek(Space(Len(SX6->X6_FIL)) + cVar))
    EndIf

    If lAchou
        aRet[SX6_ACHOU] := .T.
        aRet[SX6_DESCR] := AllTrim(AllTrim(SX6->X6_DESCRIC) + " " + AllTrim(SX6->X6_DESC1) + " " + AllTrim(SX6->X6_DESC2))
        aRet[SX6_CONTE] := AllTrim(SX6->X6_CONTEUD)
    EndIf

    RestArea(aAreaSX6)
    RestArea(aArea)
Return aRet

/*/{Protheus.doc} TextoSX6
Texto exibido nos campos virtuais a partir do retorno de LeSX6().
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param aSX6, array, retorno de LeSX6()
@param nInfo, numeric, SX6_DESCR ou SX6_CONTE
@return character, texto a exibir
/*/
Static Function TextoSX6(aSX6, nInfo)
    Local cRet := ""

    If aSX6[SX6_ACHOU]
        cRet := aSX6[nInfo]
    ElseIf nInfo == SX6_DESCR
        cRet := "*** Parâmetro não encontrado no SX6 ***"
    EndIf
Return cRet

/*/{Protheus.doc} IniVirtual
Inicializador dos campos virtuais. Na inclusão volta vazio (o gatilho
de ZP_PARAM preenche); nas demais operações lê o registro posicionado.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param nInfo, numeric, SX6_DESCR ou SX6_CONTE
@return character, texto a exibir
/*/
Static Function IniVirtual(nInfo)
    Local cRet  := ""
    Local lIncl := .F.
    Local aSX6  := {}

    If Type("INCLUI") == "L"
        lIncl := INCLUI
    EndIf

    If !lIncl
        aSX6 := LeSX6(SZP->ZP_PARAM)
        cRet := TextoSX6(aSX6, nInfo)
    EndIf
Return cRet

/*/{Protheus.doc} GatSX6
Gatilho de ZP_PARAM: carrega descrição padrão e conteúdo do SX6.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param nInfo, numeric, SX6_DESCR ou SX6_CONTE
@return character, texto a exibir
/*/
Static Function GatSX6(nInfo)
    Local oModel := FWModelActive()
    Local cParam := ""
    Local aSX6   := {}

    cParam := oModel:GetValue("SZPMASTER", "ZP_PARAM")
    aSX6   := LeSX6(cParam)
Return TextoSX6(aSX6, nInfo)

/*/{Protheus.doc} MontaColunas
Colunas extras do browse com dados do SX6 e resumo da descrição
detalhada (os campos da SZP aparecem conforme X3_BROWSE).
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@return array, colunas FWBrwColumn
/*/
Static Function MontaColunas()
    Local aColunas := {}
    Local oColuna  := Nil

    oColuna := FWBrwColumn():New()
    oColuna:SetTitle("No SX6?")
    oColuna:SetData({|| ColSX6(SZP->ZP_PARAM, SX6_ACHOU)})
    oColuna:SetType("C")
    oColuna:SetSize(3)
    aAdd(aColunas, oColuna)

    oColuna := FWBrwColumn():New()
    oColuna:SetTitle("Desc. Padrão (SX6)")
    oColuna:SetData({|| ColSX6(SZP->ZP_PARAM, SX6_DESCR)})
    oColuna:SetType("C")
    oColuna:SetSize(60)
    aAdd(aColunas, oColuna)

    oColuna := FWBrwColumn():New()
    oColuna:SetTitle("Conteúdo Atual")
    oColuna:SetData({|| ColSX6(SZP->ZP_PARAM, SX6_CONTE)})
    oColuna:SetType("C")
    oColuna:SetSize(60)
    aAdd(aColunas, oColuna)

    oColuna := FWBrwColumn():New()
    oColuna:SetTitle("Resumo Descr. Detalhada")
    oColuna:SetData({|| ColResumo()})
    oColuna:SetType("C")
    oColuna:SetSize(80)
    aAdd(aColunas, oColuna)
Return aColunas

/*/{Protheus.doc} ColSX6
Valor das colunas de SX6 no browse.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param cParam, character, nome do parâmetro
@param nInfo, numeric, SX6_ACHOU, SX6_DESCR ou SX6_CONTE
@return character, texto da coluna
/*/
Static Function ColSX6(cParam, nInfo)
    Local cRet := ""
    Local aSX6 := {}

    aSX6 := LeSX6(cParam)

    If nInfo == SX6_ACHOU
        If aSX6[SX6_ACHOU]
            cRet := "Sim"
        Else
            cRet := "Não"
        EndIf
    Else
        cRet := aSX6[nInfo]
    EndIf
Return cRet

/*/{Protheus.doc} ColResumo
Resumo (primeiros 80 caracteres, em uma linha) da descrição detalhada.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@return character, resumo
/*/
Static Function ColResumo()
    Local cTexto := ""

    cTexto := StrTran(StrTran(SZP->ZP_DESCDT, Chr(13), " "), Chr(10), " ")
Return Left(AllTrim(cTexto), 80)

/*/{Protheus.doc} Erro
Exibe a mensagem de erro de validação no padrão do MVC.
@type Static Function
@author João Vitor Camargo
@since 07/10/2026
@param cMsg, character, problema
@param cSolucao, character, solução sugerida
/*/
Static Function Erro(cMsg, cSolucao)
    Help(Nil, Nil, "SACFGA01", Nil, cMsg, 1, 0, Nil, Nil, Nil, Nil, Nil, {cSolucao})
Return
