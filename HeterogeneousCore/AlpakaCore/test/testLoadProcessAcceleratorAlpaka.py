# Load ProcessAcceleratorAlpaka and run an '@alpaka' module on the serial backend.
# Unlike testAlpakaBackendFilter.py and testProcessAcceleratorAlpaka.py, this needs
# neither Configuration.StandardSequences.Accelerators_cff nor their test modules.

import FWCore.ParameterSet.Config as cms

process = cms.Process('Test')

process.maxEvents.input = 10

process.source = cms.Source('EmptySource')

process.load('HeterogeneousCore.AlpakaCore.ProcessAcceleratorAlpaka_cfi')

process.alpakaBackendProducer = cms.EDProducer('AlpakaBackendProducer@alpaka')

process.alpakaBackendFilter = cms.EDFilter('AlpakaBackendFilter',
  producer = cms.InputTag('alpakaBackendProducer', 'backend'),
  backends = cms.vstring('SerialSync')
)

# This path only continues for events the filter rejects, and the analyzer
# always throws, so the job fails unless the filter accepts every event.
process.intProducer = cms.EDProducer('edmtest::GlobalIntProducer', value = cms.int32(1))
process.mustNotRun = cms.EDAnalyzer('edmtest::GlobalIntAnalyzer',
  source = cms.InputTag('intProducer'),
  expected = cms.int32(0)
)

process.AnyOtherBackend = cms.Path(
  process.alpakaBackendProducer + ~process.alpakaBackendFilter + process.mustNotRun,
  cms.Task(process.intProducer)
)

process.options.wantSummary = True
