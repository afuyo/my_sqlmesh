 Deduplication Assumption
                                    We’ll dedupe by the composite key policevariantident + insuranceagreement_typenem (i.e. insurance agreement number + policy type),
                                    and for each group we keep the record with the latest t1_1.
                                    We use insuranceagreement_typename because for example prepolicy an policy_h can have indeticale policevariantident.
                                    In practice, we choose the newest record for the same policevariantident and insuranceagreement_typename, eg., 16016434175525228945 but
                                    keep 15946723637052543890 for prepolicy and policy_h.

                                  |--------------------|---------------------------|--------------------|
                                  |15946723637052543890|PREPOLICY                  |20230516142711773261|
                                  |15946723637052543890|POLICY_H                   |20230518221815295637|
                                  |15947161057067612562|PREPOLICY                  |20230517200427630904|
                                  |15947547833446203282|POLICY_H                   |20231129150130943255|
                                  |16016433867548040593|PREPOLICY                  |20231129145716867187|
                                  |16016433867548040593|PREPOLICY                  |20231129145720441782|
                                  |16016434175525228945|PREPOLICY                  |20231129150130875028|
                                  |16016434175525228945|PREPOLICY                  |20231129145745283108|
                                  |16016434175525228945|POLICY_H                   |20240219231839210996|
                                  |16045576680236802961|POLICY_H                   |20240406031103995408|
                                  |16061927686097396627|POLICY_H                   |20240527222316854043|
                                  |16080258606172019665|PREPOLICY                  |20240527221946327420|
                                  |16080259468492905873|POLICY                     |20240528203311285023|
