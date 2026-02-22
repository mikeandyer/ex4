import type {
  UpdateApplicationPasswordService,
  UpdateApplicationPasswordCommand,
  UpdateApplicationPasswordResult,
} from '../services/application-passwords';

export interface UpdateApplicationPasswordDeps {
  updateApplicationPasswordService: UpdateApplicationPasswordService;
}

export class UpdateApplicationPasswordUseCase {
  constructor(private readonly deps: UpdateApplicationPasswordDeps) {}

  async execute(
    command: UpdateApplicationPasswordCommand,
  ): Promise<UpdateApplicationPasswordResult> {
    return this.deps.updateApplicationPasswordService.execute(command);
  }
}
