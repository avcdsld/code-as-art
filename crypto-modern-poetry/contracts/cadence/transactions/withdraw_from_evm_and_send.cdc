import EVM from 0xe467b9dd11fa00df
import FungibleToken from 0xf233dcee88fe0abe
import FlowToken from 0x1654653399040a61

// Withdraws FLOW from the signer's COA (Flow EVM side) and deposits it to a Cadence account.
transaction(amount: UFix64, to: Address) {
    let sentVault: @FlowToken.Vault
    let receiver: &{FungibleToken.Receiver}

    prepare(signer: auth(BorrowValue) &Account) {
        let coa = signer.storage.borrow<auth(EVM.Withdraw) &EVM.CadenceOwnedAccount>(from: /storage/evm)
            ?? panic("No COA found at /storage/evm")
        self.receiver = getAccount(to).capabilities.borrow<&{FungibleToken.Receiver}>(/public/flowTokenReceiver)
            ?? panic("Recipient has no FLOW receiver")

        let balance = EVM.Balance(attoflow: 0)
        balance.setFLOW(flow: amount)
        self.sentVault <- coa.withdraw(balance: balance)
    }

    execute {
        self.receiver.deposit(from: <- self.sentVault)
    }
}
