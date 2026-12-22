#Include "totvs.ch"

/*/{Protheus.doc} SACFGSZP
Utilitario de uso unico: abre a tabela SZP para forcar a criacao fisica
(SZP010) no banco. Nao faz parte da rotina de gestao de parametros.
Executar uma vez no ambiente de testes e depois retirar do menu.
/*/
User Function SACFGSZP()
    Local lOk := ChkFile("SZP")

    If lOk
        MsgInfo("SZP aberta/criada com sucesso.", "SACFGSZP")
        SZP->(DbCloseArea())
    Else
        MsgStop("Nao foi possivel abrir/criar a SZP. Verifique o console do AppServer.", "SACFGSZP")
    EndIf
Return
