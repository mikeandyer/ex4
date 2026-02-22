import type {
  DeleteApplicationPasswordService,
  DeleteApplicationPasswordCommand,
} from '../services/application-passwords';

export interface DeleteApplicationPasswordDeps {
  deleteApplicationPasswordService: DeleteApplicationPasswordService;
}

export interface DeleteApplicationPasswordResult {
  deleted: boolean;
}

export class DeleteApplicationPasswordUseCase {
  constructor(private readonly deps: DeleteApplicationPasswordDeps) {}

  async execute(
    command: DeleteApplicationPasswordCommand,
  ): Promise<DeleteApplicationPasswordResult> {
    await this.deps.deleteApplicationPasswordService.execute(command);
    return { deleted: true };
  }
}
