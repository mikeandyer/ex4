import type {
  CreateApplicationPasswordService,
  CreateApplicationPasswordCommand,
  CreateApplicationPasswordResult,
} from '../services/application-passwords';

export interface CreateApplicationPasswordDeps {
  createApplicationPasswordService: CreateApplicationPasswordService;
}

export class CreateApplicationPasswordUseCase {
  constructor(private readonly deps: CreateApplicationPasswordDeps) {}

  async execute(
    command: CreateApplicationPasswordCommand,
  ): Promise<CreateApplicationPasswordResult> {
    return this.deps.createApplicationPasswordService.execute(command);
  }
}
