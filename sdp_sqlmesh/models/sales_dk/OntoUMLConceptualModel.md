                <<kind>>
                Person
                  │
        ┌─────────┴─────────┐
        │                   │
  <<role>>               <<role>>
  Employee               Customer
        │                   │
        │                   │
  <<role>>              <<role>>
   Seller         AgreementHolder
           \           /
            \         /
          <<relator>>
       ProductAgreement
              │
       (specializes to)
              │
              ▼
   <<relator>> InsuranceAgreement

         <<event>>
AgreementStatusChangeActivity
      /                \
(performed by)     (performed on)
      /                \
   Seller       InsuranceAgreement

         <<event>>
CancellationActivity
      /                \
(performed by)     (performed on)
      /                \
AgreementHolder   InsuranceAgreement
